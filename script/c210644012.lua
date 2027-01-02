--Mask of Fusion
Duel.LoadScript("fiend-mask-utility.lua")
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON|CATEGORY_TODECK)
 e1:SetTarget(s.target)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_TOHAND)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_PHASE|PHASE_END)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCondition(function(e,tp) return Duel.IsTurnPlayer(tp) end)
 e2:SetCost(s.thcost)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
 FiendMask.RegisterCustom(id,s.can,s.operation)
end
function s.matfilter(c,e)
 return c:IsMonster() and (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsAbleToDeck()
  and not c:IsImmuneToEffect(e) and aux.nvfilter(c) and c:IsCanBeFusionMaterial(nil,SUMMON_TYPE_FUSION|MATERIAL_FUSION)
end
function s.materials(e,tp)
 local g=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_MZONE,0,nil,e)
 local extra=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,nil,e)
 return g+extra,extra
end
function s.ffilter(c,e,tp,mg)
 return c:IsType(TYPE_FUSION) and c:IsRace(RACE_FIEND) and c:IsLevel(8)
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION|MATERIAL_FUSION,tp,false,false) and c:CheckFusionMaterial(mg,nil,tp)
end
function s.can(e,tp)
 local mg,ext=s.materials(e,tp)
 Fusion.ExtraGroup=ext
 local ok=Duel.IsExistingMatchingCard(s.ffilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg)
 Fusion.ExtraGroup=nil
 return ok
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.can(e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
 Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_MZONE|LOCATION_GRAVE|LOCATION_REMOVED)
end
function s.operation(e,tp)
 local mg,ext=s.materials(e,tp)
 Fusion.ExtraGroup=ext
 local g=Duel.GetMatchingGroup(s.ffilter,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 if #g==0 then Fusion.ExtraGroup=nil return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,tp)
 Fusion.ExtraGroup=nil
 if #mat==0 then return false end
 tc:SetMaterial(mat)
 local hidden=mat:Filter(Card.IsFacedown,nil)
 if #hidden>0 then Duel.ConfirmCards(1-tp,hidden) end
 Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
 if not Duel.GetOperatedGroup():Includes(mat) or mat:FilterCount(Card.IsLocation,nil,LOCATION_DECK|LOCATION_EXTRA)~=#mat then return false end
 Duel.BreakEffect()
 if Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then tc:CompleteProcedure() return true end
 return false
end
function s.thfilter(c,e)
 return FiendMask.IsMaskST(c) and c:IsAbleToHand() and c:IsCanBeEffectTarget(e) and aux.nvfilter(c)
end
function s.thpool(e,tp)
 return Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_GRAVE,0,e:GetHandler(),e)
end
function s.thvalues(e,tp)
 local n=s.thpool(e,tp):GetClassCount(Card.GetCode)
 local vals={}
 for i=1,n do if FiendMask.ExactCost(tp,e,500*i) then vals[#vals+1]=i end end
 return vals
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local vals=s.thvalues(e,tp)
 if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() and #vals>0 end
 local n=#vals==1 and vals[1] or Duel.AnnounceNumber(tp,table.unpack(vals))
 Duel.PayLPCost(tp,n*500)
 Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
 e:SetLabel(n)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return false end
 if chk==0 then return #s.thvalues(e,tp)>0 end
 local n=e:GetLabel()
 local g=s.thpool(e,tp)
 local sg=aux.SelectUnselectGroup(g,e,tp,n,n,aux.dncheck,1,tp,HINTMSG_ATOHAND)
 Duel.SetTargetCard(sg)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,sg,#sg,tp,LOCATION_GRAVE)
end
function s.thop(e,tp)
 local g=Duel.GetTargetCards(e):Filter(aux.NecroValleyFilter(Card.IsAbleToHand),nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) end
end
