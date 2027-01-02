-- Opt-in named-material helper for restored custom Bonding scripts.
-- Deliberately does not modify native card rules or official Bonding scripts.
ChemicalCost = ChemicalCost or {}
local C=ChemicalCost
C.CHEMIST=210385305
function C.IsChemist(c)
 return c:IsCode(C.CHEMIST) and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup())
 and (not c:IsLocation(LOCATION_MZONE) or not c:IsFaceup() or not c:IsDisabled())
end
function C.IsNamedOrChemist(c,...)
 if c:IsLocation(LOCATION_REMOVED) and c:IsFacedown() then return false end
 return c:IsCode(...) or C.IsChemist(c)
end
function C.MatchNamedGroup(g,...)
 local names={...}
 if #g~=#names then return false end
 local cards={}
 for c in g:Iter() do cards[#cards+1]=c end
 local function rec(i,used,wild)
  if i>#names then return true end
  for j,c in ipairs(cards) do
   if not used[j] and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) then
    local exact=c:IsCode(names[i])
    local substitute=not exact and not wild and C.IsChemist(c)
    if exact or substitute then
     used[j]=true
     if rec(i+1,used,wild or substitute) then return true end
     used[j]=nil
    end
   end
  end
  return false
 end
 return rec(1,{},false)
end
local dho_names={[43017476]=true,[22587018]=true,[58071123]=true,[85066822]=true,[6022371]=true}
function C.ListsMonster(card,code)
 return card:ListsCode(code) or (card:IsCode(6890729) and dho_names[code]==true)
end

-- Alternate *activation* only for the three named stock Bonding cards.
-- The native stock activation remains unmodified and separately available.
C.StockSpecs={
 [45898858]={names={22587018,22587018,58071123},summons={85066822},loc=LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,release=true,hand=false},
 [79402185]={names={43017476,43017476,58071123},summons={85066822,6022371},loc=LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,release=true,hand=true},
 [6890729]={names={43017476,22587018,58071123},summons={6022371},loc=LOCATION_HAND|LOCATION_GRAVE,release=false},
}
function C.StockCandidate(tc,tp,...)
 return tc:IsControler(tp) and C.IsNamedOrChemist(tc,...)
end
function C.StockReleaseCheck(g,tp,exg,owner,...)
 return aux.ReleaseCheckMMZ(g,tp) and g:IsExists(C.IsChemist,1,nil) and C.MatchNamedGroup(g,...)
end
function C.StockCost(e,tp,eg,ep,ev,re,r,rp,chk)
 local spec=C.StockSpecs[e:GetHandler():GetOriginalCode()]
 if not spec then return false end
 if spec.release then
  if chk==0 then return Duel.CheckReleaseGroupCost(tp,C.StockCandidate,3,3,spec.hand,C.StockReleaseCheck,nil,tp,table.unpack(spec.names)) end
  local g=Duel.SelectReleaseGroupCost(tp,C.StockCandidate,3,3,spec.hand,C.StockReleaseCheck,nil,tp,table.unpack(spec.names))
  Duel.Release(g,REASON_COST)
 else
  local g=Duel.GetMatchingGroup(function(tc) return C.StockCandidate(tc,tp,table.unpack(spec.names)) and tc:IsAbleToDeckAsCost() end,tp,LOCATION_HAND|LOCATION_GRAVE,0,nil)
  local valid=function(sg) return sg:IsExists(C.IsChemist,1,nil) and C.MatchNamedGroup(sg,table.unpack(spec.names)) end
  if chk==0 then return aux.SelectUnselectGroup(g,e,tp,3,3,valid,0) end
  local sg=aux.SelectUnselectGroup(g,e,tp,3,3,valid,1,tp,HINTMSG_TODECK)
  Duel.ConfirmCards(1-tp,sg)
  Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
 end
end
function C.StockSSFilter(c,e,tp,spec)
 return c:IsCode(table.unpack(spec.summons)) and c:IsCanBeSpecialSummoned(e,0,tp,true,true)
end
function C.StockTarget(e,tp,eg,ep,ev,re,r,rp,chk)
 local spec=C.StockSpecs[e:GetHandler():GetOriginalCode()]
 if not spec then return false end
 if chk==0 then return (spec.release or Duel.GetLocationCount(tp,LOCATION_MZONE)>0)
 and Duel.IsExistingMatchingCard(C.StockSSFilter,tp,spec.loc,0,1,nil,e,tp,spec) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,spec.loc)
end
function C.StockOperation(e,tp)
 local spec=C.StockSpecs[e:GetHandler():GetOriginalCode()]
 if not spec or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(C.StockSSFilter),tp,spec.loc,0,1,1,nil,e,tp,spec)
 if #g>0 and Duel.SpecialSummon(g,0,tp,tp,true,true,POS_FACEUP)>0 then g:GetFirst():CompleteProcedure() end
end
function C.InstallStockGrants(c)
 aux.GlobalCheck(C,function()
  local ge=Effect.CreateEffect(c)
  ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_GRANT)
  ge:SetProperty(EFFECT_FLAG_SET_AVAILABLE|EFFECT_FLAG_IGNORE_IMMUNE)
  ge:SetTargetRange(LOCATION_HAND|LOCATION_SZONE,LOCATION_HAND|LOCATION_SZONE)
  ge:SetTarget(function(e,tc) return C.StockSpecs[tc:GetOriginalCode()]~=nil end)
  local ae=Effect.CreateEffect(c)
  ae:SetType(EFFECT_TYPE_ACTIVATE) ae:SetCode(EVENT_FREE_CHAIN)
  ae:SetDescription(aux.Stringid(C.CHEMIST,1)) ae:SetCategory(CATEGORY_SPECIAL_SUMMON)
  ae:SetCost(C.StockCost) ae:SetTarget(C.StockTarget) ae:SetOperation(C.StockOperation)
  ge:SetLabelObject(ae) Duel.RegisterEffect(ge,0)
 end)
end
