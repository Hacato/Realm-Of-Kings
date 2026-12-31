local s,id=GetID()
Duel.LoadScript("biome.lua")
local B=BiomeCustom
s.listed_series={B.SET,B.SYL}
function s.initial_effect(c)
 B.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=3 end end,function(e,tp)
  local g=Duel.GetDecktopGroup(tp,3);if #g<3 then return end
  Duel.ConfirmDecktop(tp,3);Duel.DisableShuffleCheck()
  local a=g:Filter(Card.IsAbleToGrave,nil);if #a==0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE);local sg=a:Select(tp,1,1,nil);Duel.SendtoGrave(sg,REASON_EFFECT|REASON_EXCAVATE);g:Sub(sg)
  local f=function(tc) return tc:IsLocation(LOCATION_DECK) and tc:IsMonster() and not tc:IsRitualMonster() and B.syl(tc) and (tc:IsAbleToHand() or (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false))) end
  local h=g:Filter(f,nil)
  if #h>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT);local tc=h:Select(tp,1,1,nil):GetFirst();local b=tc:IsAbleToHand();local sp=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false);if sp and (not b or Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,4))==1) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) else Duel.SendtoHand(tc,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,tc) end;g:RemoveCard(tc) end
  g:Match(Card.IsLocation,nil,LOCATION_DECK);if #g>0 then Duel.MoveSequence(g:GetFirst(),SEQ_DECKTOP);if #g>1 then Duel.SortDecktop(tp,tp,#g) end end
 end,nil,B.reveal,CATEGORY_TOGRAVE|CATEGORY_TOHAND|CATEGORY_SPECIAL_SUMMON)
 local f=function(tc) return (tc:IsSetCard(B.SYL) and tc:IsSpellTrap()) or (tc:IsSetCard(B.SET) and tc:IsSpell() and (tc:GetType()==TYPE_SPELL or tc:IsType(TYPE_QUICKPLAY))) end
 local tg,op=B.search(f,LOCATION_DECK)
 B.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,1,{id,1},tg,op,B.plantsent,nil,CATEGORY_TOHAND,EFFECT_FLAG_DELAY)
 local function rf(tc) return tc:IsMonster() and B.syl(tc) and tc:IsAbleToDeck() end
 local function sf(tc,e,tp) return tc:IsMonster() and B.syl(tc) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 B.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,2,{id,2},function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and rf(chkc) end
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(rf,tp,LOCATION_GRAVE,0,1,nil) and Duel.IsExistingMatchingCard(sf,tp,LOCATION_DECK,0,1,nil,e,tp) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);Duel.SelectTarget(tp,rf,tp,LOCATION_GRAVE,0,1,2,nil)
 end,function(e,tp)
  local g=Duel.GetTargetCards(e);if #g==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local tc=Duel.SelectMatchingCard(tp,sf,tp,LOCATION_DECK,0,1,1,nil,e,tp):GetFirst()
  if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
   for _,code in ipairs({EFFECT_DISABLE,EFFECT_DISABLE_EFFECT}) do local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_SINGLE);ef:SetCode(code);ef:SetReset(B.RESET);tc:RegisterEffect(ef) end;Duel.SpecialSummonComplete()
   Duel.SendtoDeck(g,nil,SEQ_DECKTOP,REASON_EFFECT);if #g>1 then Duel.SortDecktop(tp,tp,#g) end
  end
 end,nil,nil,CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK,EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
end
