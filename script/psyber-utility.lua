-- Psyber shared mechanics (restored from Best Packs card text)
Psyber=Psyber or {}
local p=Psyber
p.SET=0x40b
function p.card(c) return c:IsSetCard(p.SET) end
function p.mon(c) return c:IsSetCard(p.SET) and c:IsMonsterCard() end
function p.face(c) return c:IsFaceup() and p.mon(c) end
function p.psychic(c) return c:IsRace(RACE_PSYCHIC) end
function p.ban(c) return c:IsFaceup() and p.mon(c) end
function p.rmv(c) return p.face(c) and c:IsAbleToRemove() end
function p.cost(c) return p.face(c) and c:IsAbleToRemoveAsCost() end
function p.handcost(c) return p.mon(c) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToRemoveAsCost() end
function p.handrm(c) return p.mon(c) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToRemove() end
function p.other(c,monster)
 -- PZONE sequence in MR4 may be physical SZONE 0 or 4.
 local g=Duel.GetMatchingGroup(function(x) return x~=c and x:IsFaceup() and x:IsLocation(LOCATION_PZONE) and (monster and p.mon(x) or not monster and p.card(x)) end,c:GetControler(),LOCATION_PZONE,0,nil)
 return #g>0
end
function p.effect(c,idx,typ,code,range,limit,cat,prop,con,cost,tg,op)
 local e=Effect.CreateEffect(c)
 if idx~=nil then e:SetDescription(aux.Stringid(c:GetOriginalCode(),idx)) end
 e:SetType(typ)
 if code then e:SetCode(code) end
 if range then e:SetRange(range) end
 if limit then if type(limit)=="table" then e:SetCountLimit(1,limit) else e:SetCountLimit(limit) end end
 if cat then e:SetCategory(cat) end
 if prop then e:SetProperty(prop) end
 if con then e:SetCondition(con) end
 if cost then e:SetCost(cost) end
 if tg then e:SetTarget(tg) end
 if op then e:SetOperation(op) end
 c:RegisterEffect(e)
 return e
end
function p.scale(c)
 for _,code in ipairs({EFFECT_CHANGE_LSCALE,EFFECT_CHANGE_RSCALE}) do
  local e=p.effect(c,nil,EFFECT_TYPE_SINGLE,code,LOCATION_PZONE,nil,nil,EFFECT_FLAG_SINGLE_RANGE,function(e) return not p.other(e:GetHandler(),true) end)
  e:SetValue(6)
 end
end
function p.spfilter(c,e,tp)
 return p.ban(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function p.spfilter_any(c,e,tp)
 return p.mon(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function p.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(p.spfilter,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_REMOVED)
end
function p.spop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,p.spfilter,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function p.recoverfilter(c,ex)
 return p.ban(c) and (not ex or not c:IsCode(ex)) and c:IsAbleToHand()
end
function p.recovertg(ex)
 return function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and p.recoverfilter(chkc,ex) end
 if chk==0 then return Duel.IsExistingTarget(p.recoverfilter,tp,LOCATION_REMOVED,0,1,nil,ex) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectTarget(tp,p.recoverfilter,tp,LOCATION_REMOVED,0,1,1,nil,ex)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
 end
end
function p.recoverop(e,tp,eg,ep,ev,re,r,rp)
 local c=Duel.GetFirstTarget()
 if c and c:IsRelateToEffect(e) then Duel.SendtoHand(c,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,c) end
end
function p.selft(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function p.selfop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function p.temp(c,g,tp,phase)
 local flag=c:GetOriginalCode()
 if #g==0 then return end
 if Duel.Remove(g,POS_FACEUP,REASON_EFFECT|REASON_TEMPORARY)==0 then return end
 local rg=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_REMOVED)
 for tc in aux.Next(rg) do
  tc:RegisterFlagEffect(flag,RESET_EVENT|RESETS_STANDARD,0,1)
 end
 rg:KeepAlive()
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e:SetCode(EVENT_PHASE|phase)
 e:SetCountLimit(1)
 e:SetLabelObject(rg)
 e:SetReset(RESET_PHASE|phase)
 e:SetOperation(function(e)
  local g=e:GetLabelObject()
  for tc in aux.Next(g) do
   if tc:IsLocation(LOCATION_REMOVED) and tc:GetFlagEffect(flag)>0 then Duel.ReturnToField(tc) end
  end
  g:DeleteGroup();e:Reset()
 end)
 Duel.RegisterEffect(e,tp)
end
function p.ban_event(e,tp,eg,ep,ev,re,r,rp)
 return eg:IsExists(function(c) return p.ban(c) and c:IsOwner(tp) end,1,nil)
end
function p.any_ban_event(e,tp,eg,ep,ev,re,r,rp)
 return eg:IsExists(p.ban,1,nil)
end
function p.fus_event(e,tp,eg)
 return eg:IsExists(function(c) return c:IsFaceup() and c:IsRace(RACE_PSYCHIC) and c:IsType(TYPE_FUSION) end,1,nil)
end
function p.contact(c,...)
 c:EnableReviveLimit()
 Pendulum.AddProcedure(c,false)
 Fusion.AddProcMix(c,false,true,...)
 Fusion.AddContactProc(c,
  function(tp) return Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsAbleToRemoveAsCost() end,tp,LOCATION_MZONE,0,nil) end,
  function(g,tp) Duel.Remove(g,POS_FACEUP,REASON_COST|REASON_MATERIAL) end,
  function(e) return not e:GetHandler():IsLocation(LOCATION_EXTRA) or e:GetHandler():IsFaceup() end)
end
function p.pzonefilter(c) return c:IsFaceup() and p.card(c) and c:IsAbleToRemove() end
function p.pzonetg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(p.pzonefilter,tp,LOCATION_PZONE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_PZONE)
end
function p.pzoneop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,p.pzonefilter,tp,LOCATION_PZONE,0,1,1,nil)
 if #g>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)==1 and c:IsRelateToEffect(e)
  and (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1)) then
  Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
 end
end
function p.excost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsAbleToExtraAsCost() end
 Duel.SendtoDeck(c,nil,SEQ_DECKTOP,REASON_COST)
end
function p.exop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsAbleToExtra() then return end
 if Duel.SendtoDeck(c,nil,SEQ_DECKTOP,REASON_EFFECT)==0 or not c:IsLocation(LOCATION_EXTRA) then return end
 p.sptwo(e,tp)
end
function p.sptwo(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
 local g=Duel.GetMatchingGroup(p.spfilter,tp,LOCATION_REMOVED,0,nil,e,tp)
 if #g<2 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sg=g:Select(tp,2,2,nil)
 Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
end
function p.twotg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler())>=2 and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) and Duel.IsExistingMatchingCard(p.spfilter,tp,LOCATION_REMOVED,0,2,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_REMOVED)
end
function p.nonfus(c,e,tp)
 return p.spfilter(c,e,tp) and not c:IsType(TYPE_FUSION)
end
function p.float_tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(p.nonfus,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_REMOVED)
end
function p.float_op(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,p.nonfus,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function p.fusion_shared(c,id,pzone,ex,fl,quick)
 p.effect(c,pzone,quick and EFFECT_TYPE_QUICK_O or EFFECT_TYPE_IGNITION,quick and EVENT_FREE_CHAIN or nil,LOCATION_MZONE,1,CATEGORY_REMOVE,nil,nil,nil,p.pzonetg,p.pzoneop)
 if ex~=nil then
  p.effect(c,ex,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,{id,1},CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 and not e:GetHandler():IsAbleToExtra() then return false end
   return p.twotg(e,tp,eg,ep,ev,re,r,rp,chk)
  end,p.exop)
 end
 if fl~=nil then
  for _,ev in ipairs({EVENT_DESTROYED,EVENT_REMOVE}) do
   p.effect(c,fl,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,ev,nil,{id,2},CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,nil,nil,p.float_tg,p.float_op)
  end
 end
end
function p.costone(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(p.cost,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,p.cost,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function p.sptwo_op(e,tp) p.sptwo(e,tp) end
