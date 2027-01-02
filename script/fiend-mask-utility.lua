-- Scoped Fiend legacy Mask membership and payment helpers.
FiendMask=FiendMask or {}
local M=FiendMask
local mask_codes={20765952,22610082,29549364,56948373,57882509,82432018,210644011,210644012,210644013,210644015,210644016}
function M.IsMask(c)
 return c and (c:GetOriginalCode()==210644011 or c:IsCode(table.unpack(mask_codes)))
end
function M.IsMaskST(c)
 return M.IsMask(c) and c:IsType(TYPE_SPELL|TYPE_TRAP)
end
function M.IsMaskEquip(c)
 return M.IsMask(c) and c:IsType(TYPE_SPELL) and c:IsType(TYPE_EQUIP) and c:IsFaceup()
end
function M.ExactCost(tp,e,n)
 if n<=0 or Duel.GetLP(tp)<n or not Duel.CheckLPCost(tp,n) then return false end
 for _,te in ipairs({Duel.GetPlayerEffect(tp,EFFECT_LPCOST_CHANGE)}) do
  local v=te:GetValue()
  if (type(v)=="function" and v(te,e,tp,n) or v)~=n then return false end
 end
 return true
end
M.Custom=M.Custom or {}
function M.RegisterCustom(code,check,op) M.Custom[code]={check,op} end
function M.CanResolveCustom(c,e,tp)
 local cb=M.Custom[c:GetOriginalCode()]
 return cb~=nil and cb[1](e,tp)
end
function M.ResolveCustom(c,e,tp)
 local cb=M.Custom[c:GetOriginalCode()]
 if not cb then return false end
 return cb[2](e,tp)
end
-- Common resolution tax on effects whose activation snapshot has an actual field column.
function M.ColumnClass(c,ev,re,monster)
 if not re then return nil end
 local p,loc,seq=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_CONTROLER,CHAININFO_TRIGGERING_LOCATION,CHAININFO_TRIGGERING_SEQUENCE)
 if p==nil or seq==nil or loc==nil then return nil end
 if monster then
  if not re:IsMonsterEffect() or loc&LOCATION_MZONE==0 then return nil end
 else
  if not (re:IsSpellEffect() or re:IsTrapEffect()) or loc&LOCATION_SZONE==0 or seq>4 then return nil end
 end
 return c:IsColumn(seq,p,monster and LOCATION_MZONE or LOCATION_SZONE)
end
function M.ResolutionCost(e,tp,eg,ep,ev,re,r,rp,monster)
 if rp==tp then return end
 local c=e:GetHandler()
 local class=M.ColumnClass(c,ev,re,monster)
 if class==nil then return end
 if class then
  local flag=c:GetOriginalCode()*10+1
  if c:GetFlagEffect(flag)==0 then
   c:RegisterFlagEffect(flag,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
   Duel.NegateEffect(ev)
  end
 else
  if Duel.CheckLPCost(rp,500) then Duel.PayLPCost(rp,500)
  else Duel.NegateEffect(ev) end
 end
end
function M.NormalFiend(c)
 return c:IsRace(RACE_FIEND) and c:IsType(TYPE_NORMAL)
end
function M.SummonFiend(c,e,tp)
 return M.NormalFiend(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and aux.nvfilter(c)
end
function M.CostValues(e,tp)
 local values={}
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return values end
 local g=Duel.GetMatchingGroup(M.SummonFiend,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,nil,e,tp)
 local set={}
 for c in g:Iter() do
  for _,v in ipairs({c:GetAttack(),c:GetDefense()}) do
   if v and v>0 and v%100==0 and not set[v] and M.ExactCost(tp,e,v) then set[v]=true; values[#values+1]=v end
  end
 end
 table.sort(values)
 return values
end
function M.GYCost(e,tp,eg,ep,ev,re,r,rp,chk)
 local vals=M.CostValues(e,tp)
 if chk==0 then return #vals>0 end
 local value=#vals==1 and vals[1] or Duel.AnnounceNumber(tp,table.unpack(vals))
 Duel.PayLPCost(tp,value)
 e:SetLabel(value)
end
function M.GYTarget(e,tp,eg,ep,ev,re,r,rp,chk,search)
 if chk==0 then return #M.CostValues(e,tp)>0 end
 local v=e:GetLabel()
 local loc=0
 for _,zone in ipairs({LOCATION_HAND,LOCATION_DECK,LOCATION_GRAVE}) do
  if Duel.IsExistingMatchingCard(M.PaySummonFilter,tp,zone,0,1,nil,e,tp,v) then loc=loc|zone end
 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc)
 if Duel.IsExistingMatchingCard(search,tp,LOCATION_DECK,0,1,nil) then
  Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 end
end
function M.PaySummonFilter(c,e,tp,v)
 return M.SummonFiend(c,e,tp) and (c:GetAttack()==v or c:GetDefense()==v)
end
function M.GYResolve(e,tp,search)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,M.PaySummonFilter,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp,e:GetLabel())
 if #g==0 or Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 if Duel.IsExistingMatchingCard(search,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(e:GetHandler():GetOriginalCode(),1)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local sg=Duel.SelectMatchingCard(tp,search,tp,LOCATION_DECK,0,1,1,nil)
  if #sg>0 and Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,sg) end
 end
end
